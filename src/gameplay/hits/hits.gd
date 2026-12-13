## Hits, damage and defence: the module class (ADR-0018 Decisions 1 and 5;
## design/gdd/hits-damage-and-defence.md). As built by hits story 002 it only refuses: a strike
## that `HitsRules.strike_fault` names is refused and reported with one fault naming its issuer,
## touches nothing, announces nothing and is not answered (rule 5, AC-04). Resolving an acceptable
## strike, and the rest of ADR-0018's constructor, arrive with story 007.
class_name Hits
extends StrikeSink

## The log tag of every Hits entry.
const LOG_TAG: StringName = &"hits"
## The issuer named in a fault when a strike has none.
const NO_ISSUER: String = "the world"

var _kinds: Dictionary[StringName, HarmKind] = {}
var _tuning: HitsTuning
var _logger: Log
var _announcing: bool = false


## Takes the sealed kinds and knobs from `DataCatalog` and the game's log (ADR-0005). The
## parameters are the first and last of ADR-0018's constructor, in its order; story 007 adds the
## rest between them.
func _init(kinds: Array[HarmKind], tuning: HitsTuning, logger: Log) -> void:
	for kind: HarmKind in kinds:
		_kinds[kind.id] = kind
	_tuning = tuning
	_logger = logger


## True only while Hits is announcing.
func is_announcing() -> bool:
	return _announcing


## Refuses and reports a strike outside rule 5's limits (ADR-0018 Decision 5). An acceptable
## strike is taken and, until story 007, not yet resolved.
func strike(blow: Strike) -> void:
	var fault: StringName = HitsRules.strike_fault(blow, _tuning, _kinds)
	if fault != &"":
		_logger.fault(LOG_TAG, "strike refused (%s) from %s: %s" % [fault, _issuer_name(blow), blow.label])
	return


## No accounts are kept until story 010.
func accounts(_out: Array[HitAccount]) -> void:
	return


## True when `kind_id` is one of the kinds Hits was given at Boot.
func is_harm_kind(kind_id: StringName) -> bool:
	return _kinds.has(kind_id)


# The issuing system's name for a fault: the issuer adapter's class, or NO_ISSUER.
func _issuer_name(blow: Strike) -> String:
	if blow.issuer == null:
		return NO_ISSUER
	var script: Script = blow.issuer.get_script() as Script
	if script == null:
		return blow.issuer.get_class()
	var global_name: StringName = script.get_global_name()
	return String(global_name) if global_name != &"" else script.resource_path
