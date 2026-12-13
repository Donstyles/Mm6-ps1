# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P4: order of _enter_tree, _ready, _exit_tree and predelete across a place subtree.
var log_lines: PackedStringArray = []

class Logged extends Node3D:
	var sink: PackedStringArray
	func _enter_tree() -> void: sink.append("enter " + name)
	func _ready() -> void: sink.append("ready " + name)
	func _exit_tree() -> void: sink.append("exit " + name)
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE: sink.append("predelete " + name)

func mk(n: String, parent: Node) -> Logged:
	var x := Logged.new(); x.name = n; x.sink = log_lines
	if parent: parent.add_child(x)
	return x

func _initialize() -> void:
	run()

func run() -> void:
	await process_frame
	var place_root := Node3D.new(); place_root.name = "PlaceRoot"; root.add_child(place_root)
	var place := mk("Place", null)
	var cells := mk("Cells", place); mk("cell_0_0", cells); mk("cell_1_0", cells)
	var parts := mk("Parts", place); mk("part_lift", parts)
	place_root.add_child(place)
	print("P4|add_child: ", " | ".join(log_lines)); log_lines.clear()
	place_root.remove_child(place)
	print("P4|remove_child: ", " | ".join(log_lines)); log_lines.clear()
	place.free()
	print("P4|free (out of tree): ", " | ".join(log_lines)); log_lines.clear()
	var p2 := mk("Place2", null); var c2 := mk("Cells2", p2); mk("cell_a", c2); mk("cell_b", c2)
	place_root.add_child(p2); log_lines.clear()
	p2.free()
	print("P4|free (in tree): ", " | ".join(log_lines)); log_lines.clear()
	# a node freed inside another node's _exit_tree? check: is_queued_for_deletion and tree state during exit
	quit()
