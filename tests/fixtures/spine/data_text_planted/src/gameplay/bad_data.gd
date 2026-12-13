extends Node

func read() -> void:
	var a: Variant = JSON.parse_string("{}")  # D01
	var b: Variant = JSON.to_native({})  # D02
	var c: String = tr("ui.hud.paused")  # D03
	var d: String = TranslationServer.get_locale()  # D04
	var e: Variant = load("res://assets/data/core/core_knobs.json")  # D05
	var f: int = attr("x")  # OK
	var g: int = my_str("x")  # OK
