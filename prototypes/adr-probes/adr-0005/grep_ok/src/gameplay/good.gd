# PROTOTYPE - NOT FOR PRODUCTION
## Allowed forms: these must not be flagged.
class_name Good extends RefCounted
const ROWS: Array[int] = [1]
static func formula(a: float) -> float:
	return a * 2.0
var _logger: Log
var _chance: ChanceSource
func f() -> void:
	_logger.warn(&"x", "y")
	var n: float = _chance.next_float()
	var s := Good.new()
	push_error("records may use push_error (ADR-0007)")
	var fingerprint := 1
	var reseed_count := 0
	get_tree().auto_accept_quit = false
