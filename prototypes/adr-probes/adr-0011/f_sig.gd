# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class Base extends Control:
	func setup(a: int) -> void:
		pass
class Child extends Base:
	func setup(a: int, b: int) -> void:
		pass
func _initialize() -> void:
	print("parsed")
	quit()
