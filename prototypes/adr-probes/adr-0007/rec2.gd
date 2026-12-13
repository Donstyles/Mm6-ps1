# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeRec2 extends RefCounted
## Read-only property whose setter refuses loudly.
var tell: float:
	get: return _tell
	set(_v): push_error("ProbeRec2.tell is read-only")
var _tell: float = 0.5
