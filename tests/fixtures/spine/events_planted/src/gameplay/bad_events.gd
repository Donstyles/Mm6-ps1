class_name BadEvents
extends RefCounted

var _deferrer: Deferrer
var _seen: int = 0


func _setup(owner: Object) -> void:
	_deferrer.drain()  # E01
	_deferrer.enter_phase(&"f0_modes")  # E02
	owner.some.connect(_on_one, CONNECT_ONE_SHOT)  # E03
	owner.emit_signal(&"some")  # E04
	owner.other.connect(_on_two)  # E05


func _on_one() -> void:
	_seen += 1
	_deferrer.defer(_later)  # OK


func _on_two() -> void:
	self.did.emit()  # E06


func _on_three() -> void:
	await get_tree().process_frame  # E07


func _on_four() -> void:
	call_deferred(&"_later")  # E08


func _on_five(node: Node) -> void:
	node.set_deferred(&"visible", false)  # E09


func _on_six(flow: Object) -> void:
	flow.request(&"p30", null)  # E10


func _on_seven(flow: Object) -> void:
	flow.request_loading([], [], &"x", null)  # E11


func _on_eight(flow: Object) -> void:
	flow.leave(&"p30", null)  # E12


func _on_nine(flow: Object) -> void:
	flow.swap(0, 1)  # E13


func _on_ten(clock: Object) -> void:
	clock.next_phase()  # E14


func _on_eleven(flow: Object) -> void:
	flow.choose(&"a", &"b")  # E15


func _on_twelve(stream: Object) -> void:
	var f: float = stream.next_float()  # E16
	_seen = stream.next_int()  # E17


func _later() -> void:
	did.emit()  # OK
	var again: Variant = _helper_request(1)  # OK
	await get_tree().process_frame  # OK
