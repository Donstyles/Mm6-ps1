## Test double for `ShaderGlobalWriter`: records each write as `[name, value]` and touches no
## engine global (the headless renderer keeps none, probed on 4.7.2).
class_name RecordingShaderGlobalWriter
extends ShaderGlobalWriter

## Every write in order, `[name: StringName, value: float]`.
var calls: Array = []


## Records the write in place of setting the engine's global.
func set_float(global_name: StringName, value: float) -> void:
	calls.append([global_name, value])


## Every value written to `global_name`, in order.
func values_of(global_name: StringName) -> Array[float]:
	var out: Array[float] = []
	for call: Array in calls:
		if call[0] == global_name:
			out.append(call[1])
	return out
