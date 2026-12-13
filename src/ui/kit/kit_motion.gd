## Rule 42's motion declarations (Interface foundation rule 42, AC-58): what each piece kind of the
## kit does over time, so rule 42's flash count can be checked against `flash_max` before a piece
## ever draws. A flash is a piece, or a part of it, going brighter and back, or showing and hiding;
## a mark that turns or moves and keeps its brightness (the working mark) is not one.
##
## Example:
## [codeblock]
## var declared: Array[KitMotion] = KitMotion.declared(knobs)
## var too_fast: Array[StringName] = KitMotion.over_limit(declared, knobs.flash_max)   # []
## [/codeblock]
class_name KitMotion
extends RefCounted

## What a kind does over time, unasked: nothing, turns (keeping its brightness) or blinks.
enum Motion { STILL = 0, TURNS = 1, BLINKS = 2 }

## The kind of rule 6's table (one of `KitLookSchema.KINDS`).
var kind: StringName = &""
## What the kind does over time.
var motion: KitMotion.Motion = KitMotion.Motion.STILL
## Seconds between a turn's ticks, or for one whole show-and-hide of a blink; 0 when still.
var cycle_s: float = 0.0
## The positions a turning mark steps through (8 for the working mark); 1 when still.
var positions: int = 1


## One declaration. [code]KitMotion.make(&"working_mark", KitMotion.Motion.TURNS, 0.125, 8)[/code]
static func make(of_kind: StringName, what: KitMotion.Motion, cycle: float, steps: int) -> KitMotion:
	var record: KitMotion = KitMotion.new()
	record.kind = of_kind
	record.motion = what
	record.cycle_s = cycle
	record.positions = steps
	return record


## Every piece kind's declaration, one per `KitLookSchema.KINDS` entry, timed from the knobs. Only
## the working mark moves unasked: it turns one tick every `working_step` through its 8 positions
## (GDD Visual/Audio, Marks). Everything else changes only when asked (focus, a page, a value, a
## press's `press_time`, a screen's arrival), which rule 42 does not count as a flash. The text
## field's text bar is declared by the field's own story (ADR-0011 Decision 9) when it is built.
static func declared(knobs: KitKnobs) -> Array[KitMotion]:
	var out: Array[KitMotion] = []
	for of_kind: StringName in KitLookSchema.KINDS:
		if of_kind == &"working_mark":
			out.append(make(of_kind, Motion.TURNS, knobs.working_step if knobs != null else 0.0, 8))
		else:
			out.append(make(of_kind, Motion.STILL, 0.0, 1))
	return out


## The declaration for `of_kind` in `motions`, or null when it has none.
static func of_kind(motions: Array[KitMotion], kind_id: StringName) -> KitMotion:
	for record: KitMotion in motions:
		if record.kind == kind_id:
			return record
	return null


## The kinds in `motions` that flash more than `flash_max` times a second by rule 42's count
## (`UiFormulas.flashes_a_second`); empty when every one passes. Logs nothing.
static func over_limit(motions: Array[KitMotion], flash_max: float) -> Array[StringName]:
	var out: Array[StringName] = []
	for record: KitMotion in motions:
		if UiFormulas.flashes_a_second(record.motion, record.cycle_s) > flash_max:
			out.append(record.kind)
	return out
