## Hits' test strikes and bodies, from the GDD's Acceptance Criteria preamble
## (design/gdd/hits-damage-and-defence.md): the stand-in creature, the party's body and the
## default strike, a reach of range 1.4 m and half-angle 35 degrees. No file is read.
class_name HitsStrikes
extends RefCounted

## A stand-in creature's body radius, metres (AC preamble).
const STAND_IN_RADIUS: float = 0.35
## A stand-in creature's body height, metres (AC preamble).
const STAND_IN_HEIGHT: float = 1.6
## The party's body radius: Party movement and camera's `body_radius` (formula 1's table).
const PARTY_BODY_RADIUS: float = 0.4
## The default strike's range, edge to edge, metres (AC preamble).
const REACH_RANGE: float = 1.4
## The default strike's half-angle, degrees (AC preamble).
const HALF_ANGLE_DEG: float = 35.0
## Rule 7's default height band above the striker's feet, metres.
const BAND_LOW: float = 0.0
## Rule 7's default height band above the striker's feet, metres.
const BAND_HIGH: float = 2.2
## The default strike's harm, low and high.
const HARM: int = 10
## The default strike's label, a text key (ADR-0018 Decision 5).
const LABEL: StringName = &"act.test_blade.name"
## Hits' own kind (rule 18).
const KIND: StringName = &"bodily"
## AC-11's shot: speed, m/s.
const SHOT_SPEED: float = 20.0
## AC-11's shot: radius against bodies, metres.
const SHOT_RADIUS: float = 0.1
## AC-11's shot: range, metres.
const SHOT_RANGE: float = 30.0


## The AC preamble's default strike: a reach of kind `bodily` that does not use might, rolls
## quality, has lean 0, most receivers 1, falls on `one`, jolt 0 and push 0.
static func reach(issuer: StrikeIssuer = null) -> Strike:
	var blow: Strike = Strike.new()
	blow.shape = Strike.Shape.REACH
	blow.striker_radius = PARTY_BODY_RADIUS
	blow.reach_range = REACH_RANGE
	blow.half_angle_deg = HALF_ANGLE_DEG
	blow.band_low = BAND_LOW
	blow.band_high = BAND_HIGH
	blow.side = &"party"
	blow.harms_sides.append(&"hostile")
	blow.harm_low = HARM
	blow.harm_high = HARM
	blow.kind_id = KIND
	blow.uses_might = false
	blow.rolls_quality = true
	blow.lean = 0
	blow.most_receivers = 1
	blow.falls_on = Strike.FallsOn.ONE
	blow.jolt = 0
	blow.push = 0.0
	blow.reason = &"blow"
	blow.label = LABEL
	blow.issuer = issuer
	return blow


## A direct strike (rule 10) naming `named`, otherwise the default strike: no distance, angle or
## sight is tested. `striker` null is the world.
static func direct(named: Array[BearerId], issuer: StrikeIssuer = null, striker: BearerId = null) -> Strike:
	var blow: Strike = reach(issuer)
	blow.shape = Strike.Shape.DIRECT
	blow.receivers.assign(named)
	blow.striker = striker
	return blow


## A shot (rule 8) from `start` along `direction`, otherwise the default strike with the reason
## `shot`: AC-11's speed 20 m/s, radius 0.1 m, range 30 m and no drop unless given.
static func shot(start: Vector3, direction: Vector3, issuer: StrikeIssuer = null,
		striker: BearerId = null, speed: float = SHOT_SPEED, shot_range: float = SHOT_RANGE) -> Strike:
	var blow: Strike = reach(issuer)
	blow.shape = Strike.Shape.SHOT
	blow.start = start
	blow.direction = direction
	blow.speed = speed
	blow.shot_radius = SHOT_RADIUS
	blow.shot_range = shot_range
	blow.drop = 0.0
	blow.striker = striker
	blow.reason = &"shot"
	return blow


## Hits' knobs at the GDD's starting values, `overrides` merged over them, as a sealed record.
static func tuning(overrides: Dictionary = {}) -> HitsTuning:
	return HitsTuning.from_row(HitsData.knobs(overrides))


## Hits' own kinds as sealed records, in file order.
static func kind_list() -> Array[HarmKind]:
	var kinds: Array[HarmKind] = []
	for row: Dictionary in HitsData.kind_rows():
		kinds.append(HarmKind.from_row(row))
	return kinds


## Hits' own kinds keyed by id, as `HitsRules.strike_fault` takes them.
static func kinds() -> Dictionary[StringName, HarmKind]:
	var by_id: Dictionary[StringName, HarmKind] = {}
	for kind: HarmKind in kind_list():
		by_id[kind.id] = kind
	return by_id
