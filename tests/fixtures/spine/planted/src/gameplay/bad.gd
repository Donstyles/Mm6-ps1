extends Node
static var cache: Dictionary = {}  # P01
	static var indented: int = 1  # P02
func f() -> void:
	var a: Object = Engine.get_singleton("Bus")  # P03
	var b: Node = get_node("/root/Bus")  # P04
	var c: Node = $"/root/Bus"  # P05
	var d: Node = get_tree().root.get_child(0)  # P06
	var e: Node = get_tree().get_first_node_in_group("svc")  # P07
	var g: Object = load("res://x.gd").new()  # P08
	Log.warn(&"x", "y")  # P09
	print("hi")  # P10
	var r: float = randf()  # P11
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()  # P12
	const S: Script = preload("res://x.gd")  # P13
	var h: Node = get_node('/root/Bus')  # P14
	var i: Node = get_node(^"/root/Bus")  # P15
	var j: Node = get_window().get_node("Hits")  # P16
	var k: Node = get_viewport().find_child("Hits")  # P17
	var l: MainLoop = Engine.get_main_loop()  # P18
	Engine.set_meta("svc", 1)  # P19
	ProjectSettings.set_setting("a/b", 1)  # P20
	set_meta("x", 1)  # P21
	[1, 2].shuffle()  # P22
	var m: int = [1, 2].pick_random()  # P23
	var n: float = randfn(0.0, 1.0)  # P24
	var o: int = rand_from_seed(3)  # P25
	var w: Object = ClockWriter.new(view)  # P26
	var p: Array = get_tree().get_nodes_in_group("svc")  # P27
	var q: Node = get_tree().get_root()  # P28
	var s: Node = get_tree().current_scene  # P29
	var t: Node = get_node_or_null("/root/Bus")  # P30
	var u: Node = get_viewport().get_parent()  # P31
	Log.info(&"x", "y")  # P32
	Log.fault(&"x", "y")  # P33
	var v: int = randi()  # P34
	var x: float = randf_range(0.0, 1.0)  # P35
	var y: int = randi_range(0, 1)  # P36
	randomize()  # P37
	seed(1)  # P38
	printerr("x")  # P39
	var z: Object = preload("res://y.gd")  # P40
	var aa: Node = get_window().get_children()  # P41
