# PROTOTYPE - NOT FOR PRODUCTION
class_name SealProbe extends RefCounted
var tell: float:
	set(value):
		if _sealed:
			push_error("read-only: tell")
			return
		tell = value
var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("a sealed record cannot be reopened")
			return
		_sealed = value
