# PROTOTYPE - NOT FOR PRODUCTION
## App stand-in with two children; quits on frame 3 two ways (by argument).
extends Node
var frame: int = 0
var kids: Array[Node] = []
var mode: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "exit_tree"
func _ready() -> void:
	for n in ["FrameLoopLike", "SoundLike"]:
		var k := Node.new(); k.name = n; k.set_script(load("res://p8_child.gd"))
		var g := Node.new(); g.name = "Grandchild"; k.add_child(g)
		add_child(k); kids.append(k)
func _process(_d: float) -> void:
	frame += 1
	if frame == 3:
		if mode == "before_quit":
			for i in range(kids.size() - 1, -1, -1): kids[i].teardown("before quit, last step of the frame")
		print("P8 quit() mode=", mode)
		get_tree().quit()
func _exit_tree() -> void:
	print("P8 App._exit_tree: children in tree=", kids.map(func(k): return k.is_inside_tree()), " children valid=", kids.map(func(k): return is_instance_valid(k)))
	if mode == "exit_tree":
		for i in range(kids.size() - 1, -1, -1): kids[i].teardown("from App._exit_tree")
