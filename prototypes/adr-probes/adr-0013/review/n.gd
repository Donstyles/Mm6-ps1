# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _ready():
	var a=[]
	for i in 100000: a.append(str(i))
	print("STATIC ", OS.get_static_memory_usage(), " DEBUG ", OS.is_debug_build(), " PERF ", Performance.get_monitor(Performance.MEMORY_STATIC))
	get_tree().quit()
