## Test double for `ShaderGlobalWriter`: records each add, remove and write and touches no engine
## global (the headless renderer keeps none of their values, probed on 4.7.2).
class_name RecordingShaderGlobalWriter
extends ShaderGlobalWriter

## Every float write in order, `[name: StringName, value: float]`.
var calls: Array = []
## Every int write in order, `[name: StringName, value: int]`.
var int_calls: Array = []
## Every vec3 write in order, `[name: StringName, value: Vector3]`.
var vec3_calls: Array = []
## Every vec2 write in order, `[name: StringName, value: Vector2]`.
var vec2_calls: Array = []
## Every global added and not removed since: name to `[type: int, value: Variant]`.
var added: Dictionary = {}
## Every name added, in order (kept after a remove).
var add_order: Array[StringName] = []
## Every name removed, in order.
var removed: Array[StringName] = []


## Records the add in place of adding the engine's global.
func add_global(global_name: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
	added[global_name] = [type, value]
	add_order.append(global_name)


## Records the remove in place of removing the engine's global.
func remove_global(global_name: StringName) -> void:
	removed.append(global_name)
	added.erase(global_name)


## Records the write in place of setting the engine's global.
func set_float(global_name: StringName, value: float) -> void:
	calls.append([global_name, value])


## Records the write in place of setting the engine's global.
func set_int(global_name: StringName, value: int) -> void:
	int_calls.append([global_name, value])


## Records the write in place of setting the engine's global.
func set_vec3(global_name: StringName, value: Vector3) -> void:
	vec3_calls.append([global_name, value])


## Every vec3 value written to `global_name`, in order.
func vec3_values_of(global_name: StringName) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for call: Array in vec3_calls:
		if call[0] == global_name:
			out.append(call[1])
	return out


## Every int value written to `global_name`, in order.
func int_values_of(global_name: StringName) -> Array[int]:
	var out: Array[int] = []
	for call: Array in int_calls:
		if call[0] == global_name:
			out.append(call[1])
	return out


## Every value written to `global_name`, in order.
func values_of(global_name: StringName) -> Array[float]:
	var out: Array[float] = []
	for call: Array in calls:
		if call[0] == global_name:
			out.append(call[1])
	return out


## The value `global_name` was added with, or null when it is not added.
func value_added(global_name: StringName) -> Variant:
	return added[global_name][1] if added.has(global_name) else null


## The type `global_name` was added with, or -1 when it is not added.
func type_added(global_name: StringName) -> int:
	return added[global_name][0] if added.has(global_name) else -1


## Records the write in place of setting the engine's global.
func set_vec2(global_name: StringName, value: Vector2) -> void:
	vec2_calls.append([global_name, value])
