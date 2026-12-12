# PROTOTYPE - NOT FOR PRODUCTION
# Can an AudioEffect be written in GDScript in 4.7.2? Its instance's _process takes raw pointers.
extends AudioEffect

var calls := 0
## Shared with the instance so the test can read how often _process ran.
var counter: Array[int] = [0]


func _instantiate() -> AudioEffectInstance:
	calls += 1
	var inst := GdEffectInstance.new()
	inst.counter = counter
	return inst


var process_calls: int:
	get:
		return counter[0]


class GdEffectInstance extends AudioEffectInstance:
	var counter: Array[int]

	func _process(src_buffer, r_dst_buffer, frame_count: int) -> void:
		counter[0] += 1
