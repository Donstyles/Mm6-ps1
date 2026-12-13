## Rule 25's account of one hit, every part by name (ADR-0018 Decision 5, Key Interfaces). Filled
## by the rules while the hit is worked out, then kept and never written again (Decision 2).
class_name HitAccount
extends RefCounted

## The strike's label, a text key.
var label: StringName
## The hero named before the label; -1 for none.
var label_slot: int = -1
## Who struck; null for the world.
var striker: BearerId
## Who was hit: a hero or a creature, never the party.
var receiver: BearerId
## For a hero: the odds it was this hero (formula 2); 0 for a creature.
var hero_odds: float
## The receiver was open (rule 16).
var was_open: bool
## Formula 4's roll; 0 when open or not rolled.
var quality_roll: int
## Formula 3's parts.
var lean_keenness: int
## Formula 3: the receiver's slip.
var lean_slip: int
## Formula 3: the Fortune part.
var lean_fortune: int
## Formula 3: the strike's own lean.
var lean_strike: int
## Formula 5's inputs and steps.
var harm_low: int
## Formula 5: high end of the roll.
var harm_high: int
## Formula 5: the harm rolled.
var harm_rolled: int
## Formula 5: might added.
var might_added: int
## Formula 5: the quality multiplier.
var quality_mult: float
## Formula 5: what armour took.
var armour_taken: float
## Formula 5: whether `armour_leak` applied.
var leak_applied: bool
## Rule 18: the ward stat read, `ward_<kind>`.
var ward_stat: StringName
## Rule 18: the ward in per cent.
var ward_pct: int
## Formula 5's result.
var harm_worked: int
## What the owner really took.
var harm_taken: int
## Formula 6: the jolt worked out.
var jolt_worked: int
## Formula 6: the receiver's footing.
var footing: int
## Formula 6: whether it staggered.
var staggered: bool
## Rule 22: the push speed given.
var push_speed: float
