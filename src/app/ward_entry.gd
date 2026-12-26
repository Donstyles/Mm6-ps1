## Entry for the campaign title. Portable builds own their own title and start gesture.
class_name WardEntry
extends "res://src/market/market.gd"

var request: StringName
var return_to_title: Callable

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
			return_to_title.call_deferred()
			return
		_start()
		return
	super()

func leave_label() -> String:
	return "Return to title"

func _leave_saved_watch() -> void:
	active = false
	return_to_title.call_deferred()
