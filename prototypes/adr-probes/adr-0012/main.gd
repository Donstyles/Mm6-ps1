# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var n := "env" if args.is_empty() else args[0]
	print("[main] test=%s driver=%s mix_rate=%d buses=%d" % [n, AudioServer.get_driver_name(), AudioServer.get_mix_rate(), AudioServer.bus_count])
	var scr: GDScript = load("res://t/%s.gd" % n)
	var t: Node = scr.new()
	add_child(t)
