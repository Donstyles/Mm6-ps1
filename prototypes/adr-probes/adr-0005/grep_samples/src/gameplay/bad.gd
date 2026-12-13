# PROTOTYPE - NOT FOR PRODUCTION
class_name Bad extends RefCounted
static var cache: Dictionary = {}
  static var indented := 1
func f() -> void:
	var a = Engine.get_singleton("Bus")
	var b = get_node("/root/Bus")
	var c = $"/root/Bus"
	var d = get_tree().root.get_child(0)
	var e = get_tree().get_first_node_in_group("svc")
	var g = load("res://x.gd").new()
	Log.warn(&"x", "y")
	print("hi")
	var r = randf()
	var rng = RandomNumberGenerator.new()
	const S := preload("res://x.gd")
	var h = get_node('/root/Bus')
	var i = get_node(^"/root/Bus")
	var j = get_window().get_node("Hits")
	var k = get_viewport().find_child("Hits")
	var l = Engine.get_main_loop()
	Engine.set_meta("svc", 1)
	ProjectSettings.set_setting("a/b", 1)
	set_meta("x", 1)
	[1, 2].shuffle()
	var m = [1, 2].pick_random()
	var n = randfn(0.0, 1.0)
	var o = rand_from_seed(3)
	var w = ClockWriter.new(view)
