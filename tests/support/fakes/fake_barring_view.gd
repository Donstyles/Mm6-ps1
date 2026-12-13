## Test double for `BarringView` (party movement story 009): answers true for the creatures a test
## marks as barring the way, false for every other bearer.
class_name FakeBarringView
extends BarringView

var _marked: Array[BearerId] = []


## Marks `creature` as barring the way.
func mark(creature: BearerId) -> void:
	_marked.append(creature)


func bars_the_way(creature: BearerId) -> bool:
	for marked: BearerId in _marked:
		if marked.equals(creature):
			return true
	return false
