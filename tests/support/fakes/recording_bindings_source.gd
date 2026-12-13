## Test double for `BindingsSource`: counts the asks and answers with the rows it was given.
class_name RecordingBindingsSource
extends BindingsSource

## Rows handed out on each ask.
var rows: Array[Dictionary] = []
## How many times `saved_bindings` was called.
var asked: int = 0


func saved_bindings(out: Array[Dictionary]) -> void:
	asked += 1
	out.clear()
	out.append_array(rows)
