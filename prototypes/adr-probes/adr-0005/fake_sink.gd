# PROTOTYPE - NOT FOR PRODUCTION
class_name FakeSink extends BaseSink
var calls: Array[int] = []
func strike(amount: int) -> void:
	calls.append(amount)
	struck.emit(amount)
