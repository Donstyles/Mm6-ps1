# PROTOTYPE - NOT FOR PRODUCTION
# Runs one test chosen on the command line: godot --headless --path . -- probe
extends Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var name := "probe" if args.is_empty() else args[0]
	var path := "res://tests/%s.gd" % name
	if not ResourceLoader.exists(path):
		push_error("no test " + path)
		get_tree().quit(2)
		return
	print("[main] test=%s driver=%s mix_rate=%d latency=%.4f" % [name, AudioServer.get_driver_name(), AudioServer.get_mix_rate(), AudioServer.get_output_latency()])
	var scr: GDScript = load(path)
	if scr == null or not scr.can_instantiate():
		push_error("test failed to load: " + path)
		get_tree().quit(3)
		return
	var t: Node = scr.new()
	t.name = name
	add_child(t)
