# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class Counter extends RefCounted:
	static var made: int = 0
	const TABLE: Array[int] = [1, 2]
	const MAP: Dictionary = {"a": 1}
	func _init() -> void:
		made += 1
func _initialize() -> void:
	_a(); _b(); _c()
	quit()
func _a() -> void:
	Counter.new(); Counter.new()
	print("P5a static var after two instances (a 'test' each): made=", Counter.made)
func _b() -> void:
	print("P5b const Array read-only=", Counter.TABLE.is_read_only())
	var t: Array[int] = Counter.TABLE
	t.append(3)
	print("  after append through an alias: ", Counter.TABLE)
func _c() -> void:
	print("P5c const Dictionary read-only=", Counter.MAP.is_read_only())
	var m: Dictionary = Counter.MAP
	m["b"] = 2
	print("  after set through an alias: ", Counter.MAP)
