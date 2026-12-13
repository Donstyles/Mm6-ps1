## The one door through which `RenderBridge` writes a global shader value (ADR-0002 Key
## Interfaces: the bridge is the one writer of the global shader values). This class sets the
## engine's own globals through `RenderingServer`; tests hand the bridge a recording double in
## its place (`tests/support/fakes/recording_shader_global_writer.gd`), since the headless
## renderer keeps no global values (probed on 4.7.2).
## Not thread-safe: call it from the main thread, in the frame loop's steps.
##
## Example:
## [codeblock]
## var globals: ShaderGlobalWriter = ShaderGlobalWriter.new()
## globals.add_global(&"world_time", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
## globals.set_float(&"world_time", 10.0)
## globals.set_int(&"mover_count", 2)
## globals.set_vec3(&"sun_toward", Vector3.UP)
## globals.remove_global(&"world_time")
## [/codeblock]
class_name ShaderGlobalWriter
extends RefCounted


## Sets the float global `global_name` to `value`. The global must already have been added
## (story 005's `RenderBridge.setup`): under Compatibility the engine reports an error for a global
## that was never added (probed on 4.7.2, windowed).
func set_float(global_name: StringName, value: float) -> void:
	RenderingServer.global_shader_parameter_set(global_name, value)


## Sets the int global `global_name` to `value` (`mover_count`, period-rendering story 004). The
## global must already have been added, as for `set_float`.
func set_int(global_name: StringName, value: int) -> void:
	RenderingServer.global_shader_parameter_set(global_name, value)


## Sets the vec3 global `global_name` to `value` (`sun_toward`, period-rendering story 021). The
## global must already have been added, as for `set_float`.
func set_vec3(global_name: StringName, value: Vector3) -> void:
	RenderingServer.global_shader_parameter_set(global_name, value)


## Sets the vec2 global `global_name` to `value` (`haze_tone_span`, period-rendering story 029). The
## global must already have been added, as for `set_float`.
func set_vec2(global_name: StringName, value: Vector2) -> void:
	RenderingServer.global_shader_parameter_set(global_name, value)


## Adds the global `global_name` of `type` with `value` (story 005). Adding a name that is already
## added is an engine error under both the headless and the Compatibility renderer (probed on
## 4.7.2), so only `RenderBridge.setup` calls it, once a name, and `teardown` removes them.
func add_global(global_name: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
	RenderingServer.global_shader_parameter_add(global_name, type, value)


## Removes the global `global_name` (story 005, `RenderBridge.teardown`). Removed by name, since
## listing the globals outside the editor is an engine error under Compatibility (probed on 4.7.2).
func remove_global(global_name: StringName) -> void:
	RenderingServer.global_shader_parameter_remove(global_name)
