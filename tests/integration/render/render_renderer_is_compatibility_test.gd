## Period rendering story 001 (ADR-0002 Decision 1, Migration Plan): the renderer is
## Compatibility. Reads the running engine's project settings and `RenderingServer`, and the
## `rendering:` line of `project.yaml`. Run headless the engine reports the configured method
## (probed on 4.7.2), so the method is read here; the driver (`opengl3`) is only seen with a
## display and is checked by the windowed run in the story's evidence.
extends "res://tests/support/test_case.gd"

const METHOD_KEY: String = "rendering/renderer/rendering_method"
const MOBILE_KEY: String = "rendering/renderer/rendering_method.mobile"
const FEATURES_KEY: String = "application/config/features"
const LIGHTS_PER_OBJECT_KEY: String = "rendering/limits/opengl/max_lights_per_object"
const RENDERABLE_LIGHTS_KEY: String = "rendering/limits/opengl/max_renderable_lights"
const COMPATIBILITY: String = "gl_compatibility"
const FEATURE_NAME: String = "GL Compatibility"
const OLD_FEATURE_NAME: String = "Forward Plus"
const PROJECT_GODOT: String = "res://project.godot"
const PROJECT_YAML: String = "res://project.yaml"
## ADR-0002 Key Interfaces, "Lights per mesh": the engine defaults are the decision.
const LIGHTS_PER_OBJECT_DEFAULT: int = 8
const RENDERABLE_LIGHTS_DEFAULT: int = 32


func test_both_renderer_keys_name_gl_compatibility() -> void:
	assert_eq(str(ProjectSettings.get_setting(METHOD_KEY)), COMPATIBILITY, METHOD_KEY)
	assert_eq(str(ProjectSettings.get_setting(MOBILE_KEY)), COMPATIBILITY, MOBILE_KEY)


func test_the_feature_list_names_gl_compatibility_and_not_forward_plus() -> void:
	var features: PackedStringArray = ProjectSettings.get_setting(FEATURES_KEY)
	assert_true(features.has(FEATURE_NAME), "features %s lack %s" % [features, FEATURE_NAME])
	assert_false(features.has(OLD_FEATURE_NAME), "features %s still name %s" % [features, OLD_FEATURE_NAME])


func test_the_running_engine_reports_gl_compatibility() -> void:
	assert_eq(RenderingServer.get_current_rendering_method(), COMPATIBILITY)


func test_project_yaml_rendering_line_reads_compatibility() -> void:
	var text: String = FileAccess.get_file_as_string(PROJECT_YAML)
	assert_ne(text, "", "project.yaml could not be read")
	var line_rule: RegEx = RegEx.create_from_string("(?m)^\\s+rendering:\\s*\"([^\"]*)\"\\s*$")
	var found: Array[RegExMatch] = line_rule.search_all(text)
	assert_eq(found.size(), 1, "expected one rendering: line in project.yaml")
	if found.size() == 1:
		assert_eq(found[0].get_string(1), "Compatibility")


func test_light_limits_stay_the_unwritten_defaults() -> void:
	assert_eq(int(ProjectSettings.get_setting(LIGHTS_PER_OBJECT_KEY)), LIGHTS_PER_OBJECT_DEFAULT)
	assert_eq(int(ProjectSettings.get_setting(RENDERABLE_LIGHTS_KEY)), RENDERABLE_LIGHTS_DEFAULT)
	var text: String = FileAccess.get_file_as_string(PROJECT_GODOT)
	assert_false(text.contains("max_lights_per_object"), "project.godot writes max_lights_per_object")
	assert_false(text.contains("max_renderable_lights"), "project.godot writes max_renderable_lights")
