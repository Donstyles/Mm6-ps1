# PROTOTYPE - NOT FOR PRODUCTION
@tool
extends Control
## P8 editor half: under the headless editor, move the child piece, then save the scene.
var _t := 0
func _process(_d: float) -> void:
	if not Engine.is_editor_hint(): return
	_t += 1
	if _t == 30:
		var p := get_node("Piece") as DragPiece
		p.position = Vector2(101, 52)
		print("P8h editor move: place_u ", p.place_u, " derived ", p.derived)
		EditorInterface.save_scene()
	if _t == 40:
		var p := get_node("Piece") as DragPiece
		print("P8i saves seen ", p.saves, " place_u ", p.place_u)
