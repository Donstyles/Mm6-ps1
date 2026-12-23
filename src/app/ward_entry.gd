## Entry for the campaign title. Portable builds own their own title and start gesture.
class_name WardEntry
extends "res://src/market/market.gd"

var request: StringName

static func has_watch() -> bool:
	return LanternRite.new().resume()

func _ready() -> void:
	await super()
	if not active:
		return
	if rite.unreadable or (request==&"new_game" and LanternRite.exists()):
		_show(Mode.RESET)
	else:
		_start()

func _pause() -> void:
	if hearth==null and panel==Mode.RESET:
		if rite.unreadable:
			get_tree().change_scene_to_file("res://src/app/app.tscn")
			return
		_start()
		return
	super()
