extends Node

func read() -> Variant:
	return JSON.to_native({})  # OK
