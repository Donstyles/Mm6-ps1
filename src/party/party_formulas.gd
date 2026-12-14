## Heroes and party's formulas (GDD Formulas 1 to 6; ADR-0018 Decision 1 and Key Interfaces): one
## pure static function per formula over plain whole numbers. Knobs and data are arguments, never
## constants; nothing here holds a module, a clock or a log, or makes an engine call. Every
## function works in whole numbers, so a true half step is never lost to float error.
##
## Example:
## [codeblock]
## var brawn: int = clampi(PartyFormulas.final_in_steps(18, 3, -10), 1, 99)  # 19
## var edge: int = PartyFormulas.edge(brawn, tuning.attr_baseline, tuning.attr_step)  # 2
## [/codeblock]
class_name PartyFormulas
extends RefCounted


## Formula 1, the final value of a stat, in whole steps before the owner's clamp to the stat's
## lowest and highest. `base_steps + flat_steps` is multiplied by `max(0, 100 + pct_total)`; a
## product below 0 is held at 0; the result is divided by 100 with a half rounded up. A stat of
## step 0.01 is passed in hundredths. Example: (18 + 3) x 90 = 1,890, and 1,890 / 100 = 18.9,
## which rounds to 19; 35 at +30% is 45.5, which rounds up to 46.
static func final_in_steps(base_steps: int, flat_steps: int, pct_total: int) -> int:
	var product: int = maxi(0, (base_steps + flat_steps) * maxi(0, 100 + pct_total))
	return (product + 50) / 100


## Formula 2, edge: `floor((attribute_final - baseline) / step)`, rounded down, not toward zero,
## so every band is `step` wide. `step` is at least 1 (the loader refuses less). Example: with
## baseline 10 and step 4, Brawn 19 gives 2 and Aim 9 gives -1.
static func edge(attribute_final: int, baseline: int, step: int) -> int:
	var above: int = attribute_final - baseline
	return (above - posmod(above, step)) / step


## Formula 3, the base of the health limit: `base_health + grit_final x per_grit`. Example: Aldith
## the Warden at Grit 16: 44 + 16 x 4 = 108.
static func max_health_base(base_health: int, grit_final: int, per_grit: int) -> int:
	return base_health + grit_final * per_grit


## Formula 4, the base of the mana limit: `base_mana + casting_final x per_point` for a calling
## that casts, 0 for one that does not, whatever its numbers. Example: Tobin the Scrivener at
## Wits 18: 12 + 18 x 3 = 66.
static func max_mana_base(base_mana: int, casting_final: int, per_point: int, casts: bool) -> int:
	if not casts:
		return 0
	return base_mana + casting_final * per_point


## Formula 5, the health band: Down at 0; else Grave when `health x 100 <= max_health x
## grave_pct`; else Hurt when `health x 100 <= max_health x hurt_pct`; else Whole. Only whole
## numbers are compared. Example: limit 108 at grave 25 and hurt 50: 55 Whole, 54 Hurt, 27 Grave.
static func health_band(health: int, max_health: int, grave_pct: int, hurt_pct: int) -> PartyStats.Band:
	if health == 0:
		return PartyStats.Band.DOWN
	if health * 100 <= max_health * grave_pct:
		return PartyStats.Band.GRAVE
	if health * 100 <= max_health * hurt_pct:
		return PartyStats.Band.HURT
	return PartyStats.Band.WHOLE


## Formula 6, the amount applied to a pool: `clamp(pool + amount, 0, pool_limit) - pool`. The pool
## afterwards is `pool + applied`. Example: health 30 of 108 harmed by 45 applies -30; healed by
## 100 applies 78. A pool limit of 0 applies 0 to every change.
static func applied(pool: int, amount: int, pool_limit: int) -> int:
	return clampi(pool + amount, 0, pool_limit) - pool
