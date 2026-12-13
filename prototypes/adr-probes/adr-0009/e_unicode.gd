# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	for k in [KEY_W, KEY_1, KEY_SPACE, KEY_ENTER, KEY_BACKSPACE, KEY_DELETE, KEY_ESCAPE, KEY_F5, KEY_SHIFT, KEY_SEMICOLON, KEY_KP_1, KEY_LEFT]:
		print("%s unicode=%s" % [OS.get_keycode_string(k), OS.is_keycode_unicode(k)])
	quit()
