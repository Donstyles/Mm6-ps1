# PROTOTYPE - NOT FOR PRODUCTION
## Holds a BaseSink typed; takes it in _init.
class_name UserOfSink extends RefCounted
var _sink: BaseSink
var heard: Array[int] = []
func _init(sink: BaseSink) -> void:
	_sink = sink
	_sink.struck.connect(_on_struck)
func hit(n: int) -> void:
	_sink.strike(n)
func _on_struck(amount: int) -> void:
	heard.append(amount)
func teardown() -> void:
	if _sink.struck.is_connected(_on_struck):
		_sink.struck.disconnect(_on_struck)
