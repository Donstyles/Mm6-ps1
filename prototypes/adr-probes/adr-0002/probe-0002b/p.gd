# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Probe for ADR-0002's Migration Plan: the renderer setting keys and their defaults in 4.7.2.
func _init() -> void:
	for k in ["rendering/renderer/rendering_method", "rendering/renderer/rendering_method.mobile",
			"rendering/renderer/rendering_method.web",
			"rendering/limits/opengl/max_lights_per_object", "rendering/limits/opengl/max_renderable_lights"]:
		print(k, " has=", ProjectSettings.has_setting(k), " value=", ProjectSettings.get_setting(k, "<none>"))
	print("current method: ", RenderingServer.get_current_rendering_method())
	quit()
