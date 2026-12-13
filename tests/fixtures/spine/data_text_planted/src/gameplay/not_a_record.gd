extends Node

func poke(record: Object) -> void:
	record._sealed = false  # D06
	_sealed_array([])  # OK
