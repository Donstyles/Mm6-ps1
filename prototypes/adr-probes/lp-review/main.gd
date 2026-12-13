# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
var n := 0
class Probe extends Node:
	func _ready(): print("PROBE _ready ran")
func _init():
	print("tree in init; root=", root)
	var p := Probe.new()
	root.add_child(p)
	print("after add_child in _init (ready ran above if printed)")
	var f := FixedChance.new()
	print(f.next_int(3,4))
	var cs = load("res://a.gd").new() if false else null
	quit(0)
