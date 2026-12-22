## Entry for the campaign title. Portable builds own their own title and start gesture.
class_name WardEntry
extends "res://src/market/market.gd"

var request: StringName
var choosing: bool = false

static func has_watch() -> bool:
	return Rite.new().restore()

func _ready() -> void:
	await super()
	if not active:
		return
	if request==&"new_game" and FileAccess.file_exists(Rite.SAVE):
		choosing = true
		set_physics_process(false)
		_show(Mode.RESET)
	else:
		_start()

func _use() -> void:
	var replacing: bool = choosing and panel==Mode.RESET
	super()
	if replacing:
		choosing = false
		set_physics_process(true)
		_start()

func _pause() -> void:
	if choosing and panel==Mode.RESET:
		if not has_watch():
			get_tree().change_scene_to_file("res://src/app/app.tscn")
			return
		choosing = false
		set_physics_process(true)
		_start()
		return
	super()
