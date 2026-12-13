## One request to do harm at one moment (GDD rules 5 and 6). ADR-0010 Decision 11's shape fields
## and rule 5's harm fields, one to one (ADR-0018 Decision 5, Key Interfaces). Handed over, not
## lent: Hits owns a `Strike` from the `strike()` call on, and an issuer makes a new one for each
## strike (ADR-0018 Decision 2). Limits are checked by `HitsRules.strike_fault`.
class_name Strike
extends RefCounted

## Rule 6's four shapes (ADR-0010 Decision 11).
enum Shape { REACH = 0, SHOT = 1, BURST = 2, DIRECT = 3 }
## Rule 14: when it touches the party, one hero or all of them.
enum FallsOn { ONE = 0, ALL = 1 }

## Rule 5's fixed limit on a strike's own lean, plus or minus (not a Tuning Knob).
const LEAN_LIMIT: int = 40
## Rule 5's fixed top of a strike's jolt (not a Tuning Knob).
const JOLT_MAX: int = 100
## Rule 5's fixed top of a strike's push, m/s: Party movement's own push limit (rule 22).
const PUSH_MAX: float = 8.0

## Which of rule 6's shapes this strike is.
var shape: Strike.Shape = Strike.Shape.REACH

## Reach (rule 7): the striker's feet.
var feet: Vector3
## Reach: the striker's facing, radians in [0, TAU), as ADR-0010's facing.
var facing: float
## Reach: the striker's body radius, metres.
var striker_radius: float
## Reach: range edge to edge, metres.
var reach_range: float
## Reach: half-angle about the facing, degrees.
var half_angle_deg: float
## Reach: bottom of the height band above the striker's feet, metres.
var band_low: float
## Reach: top of the height band above the striker's feet, metres.
var band_high: float

## Shot (rule 8): where it starts.
var start: Vector3
## Shot: the way it flies.
var direction: Vector3
## Shot: speed, m/s.
var speed: float
## Shot: radius against bodies, metres.
var shot_radius: float
## Shot: how far it flies before it is spent, metres.
var shot_range: float
## Shot: its drop.
var drop: float

## Direct (rule 10): the receivers it names; no distance, angle or sight test.
var receivers: Array[BearerId] = []

## Burst (rule 9): its centre.
var centre: Vector3
## Burst: its radius, metres.
var burst_radius: float

## The issuer's reply adapter (ADR-0010 Decision 11); null when nobody is answered.
var issuer: StrikeIssuer
## The issuer's own number for this strike, carried back in the answer.
var ticket: int

## Who strikes; null for the world (ADR-0018 Key Interfaces).
var striker: BearerId
## Rule 3: `party`, `hostile`, `folk` or `world`.
var side: StringName
## Rule 3: the sides this strike may harm.
var harms_sides: Array[StringName] = []
## Rule 5: harm before anything is added or taken, low end. 0 to `harm_cap`.
var harm_low: int
## Rule 5: harm high end; never below `harm_low`.
var harm_high: int
## Rule 18: a `hits_kinds` id.
var kind_id: StringName
## Rule 17: whether the striker's `might` is added.
var uses_might: bool
## Rule 15: whether the quality roll is made; if not, the blow is solid.
var rolls_quality: bool
## Rule 15: the strike's own lean, -40 to 40.
var lean: int
## Rule 13: how many receivers it may harm, 1 to `max_targets_limit`.
var most_receivers: int
## Rule 14: one hero or all, when it touches the party.
var falls_on: Strike.FallsOn = Strike.FallsOn.ONE
## Rule 21: 0 to 100.
var jolt: int
## Rule 22: 0 to 8 m/s.
var push: float
## Rule 5: for harm that no armour could meet.
var ignores_armour: bool
## Rule 5: for harm that no ward could meet.
var ignores_wards: bool
## Rule 5: the word passed to "take harm" (`blow`, `shot`, `blast`, `fall`, `return`, ...).
var reason: StringName
## Rule 25: the text key the account shows; never empty.
var label: StringName
## The hero whose name the account shows before the label; -1 for none (ADR-0018 Decision 5).
var label_slot: int = -1
