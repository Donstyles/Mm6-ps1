class_name WireOk
extends RefCounted

func wire(owner: Object, listener: Object) -> void:
	owner.some.connect(listener._on_some)  # OK
