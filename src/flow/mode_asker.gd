## A token for one module that may ask for modes. App makes one at Boot for each such module; the
## asker that entered a mode owns it. Tokens are compared with `is_same`, never by label
## (ADR-0004 Decision 9).
class_name ModeAsker
extends RefCounted

var _label: StringName


## Builds a token; two tokens with one label are still two askers.
func _init(label: StringName) -> void:
	_label = label


## The label, for logs only.
func label() -> StringName:
	return _label
