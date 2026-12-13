# PROTOTYPE - NOT FOR PRODUCTION
## Narrow abstract base, with a signal.
@abstract class_name BaseSink extends RefCounted
signal struck(amount: int)
@abstract func strike(amount: int) -> void
## A concrete helper on the base is allowed.
func describe() -> String:
	return "sink"
