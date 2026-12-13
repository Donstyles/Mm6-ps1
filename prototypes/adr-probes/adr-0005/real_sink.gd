# PROTOTYPE - NOT FOR PRODUCTION
class_name RealSink extends BaseSink
var total: int = 0
func strike(amount: int) -> void:
	total += amount
	struck.emit(amount)
