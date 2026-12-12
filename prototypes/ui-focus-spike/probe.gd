# PROTOTYPE - NOT FOR PRODUCTION
# Probe: prints setting hints and accessibility status of this run.
extends SceneTree
func _initialize() -> void:
	for p in ProjectSettings.get_property_list():
		var n: String = p.name
		if n.contains("focus") or n.begins_with("accessibility/") or n.contains("mouse_cursor"):
			print("SET|", n, "|hint=", p.hint, "|hint_string=", p.hint_string, "|value=", ProjectSettings.get_setting(n))
	print("DS|name=", DisplayServer.get_name())
	print("DS|has_feature_screen_reader=", DisplayServer.has_feature(DisplayServer.FEATURE_ACCESSIBILITY_SCREEN_READER))
	print("DS|screen_reader_active=", DisplayServer.accessibility_screen_reader_active())
	print("AS|is_supported=", AccessibilityServer.is_supported())
	print("TREE|acc_supported=", is_accessibility_supported(), "|acc_enabled=", is_accessibility_enabled())
	quit()
