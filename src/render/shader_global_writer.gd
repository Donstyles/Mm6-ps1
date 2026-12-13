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
## globals.set_float(&"world_time", 10.0)
## [/codeblock]
class_name ShaderGlobalWriter
extends RefCounted


## Sets the float global `global_name` to `value`. The global must already have been added
## (story 005's `RenderBridge.setup`): under Compatibility the engine reports an error for a global
## that was never added (probed on 4.7.2, windowed).
func set_float(global_name: StringName, value: float) -> void:
	RenderingServer.global_shader_parameter_set(global_name, value)
