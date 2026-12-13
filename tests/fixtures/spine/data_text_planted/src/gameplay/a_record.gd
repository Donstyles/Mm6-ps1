extends RefCounted

var _sealed: bool = false  # OK

func seal() -> void:
	_sealed = true  # OK
