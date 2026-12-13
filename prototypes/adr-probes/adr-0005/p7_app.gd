# PROTOTYPE - NOT FOR PRODUCTION
## Stands in for App (main scene root). Quits from _process on frame 3; logs what runs after.
extends Node
var frame: int = 0
func _ready() -> void:
	print("P7 _ready")
func _process(_d: float) -> void:
	frame += 1
	if frame == 3:
		print("P7 quit() in frame 3")
		get_tree().quit()
func _exit_tree() -> void:
	print("P7 _exit_tree after quit, frame=", frame, " inside_tree=", is_inside_tree())
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		print("P7 PREDELETE")
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("P7 close request")
