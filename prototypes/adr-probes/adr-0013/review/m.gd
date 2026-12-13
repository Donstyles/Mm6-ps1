# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	var a=[]
	for i in 100000: a.append(str(i))
	print("STATIC ", OS.get_static_memory_usage(), " DEBUG ", OS.is_debug_build())
	quit()
