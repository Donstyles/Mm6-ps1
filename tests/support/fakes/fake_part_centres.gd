## Place pipeline story 022: travelling parts' centres a test sets; `move` raises the serial.
class_name FakePartCentres
extends PartCentres

var _serial: int = 0
var _centres: Dictionary[int, Vector3] = {}


## Puts part `part`'s centre at `at` and raises the move serial.
func move(part: int, at: Vector3) -> void:
	_centres[part] = at
	_serial += 1


func move_serial() -> int:
	return _serial


func centre_of(part: int) -> Vector3:
	return _centres.get(part, Vector3.ZERO)
