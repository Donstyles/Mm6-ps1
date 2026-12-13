## Test double for `AppExit`: `close_requested()` returns what a test set; counts the wishes.
class_name RecordingAppExit
extends AppExit

## What `close_requested()` answers.
var close_asked: bool = false
## How many times `exit_after_frame()` was called.
var exit_wishes: int = 0


## Returns `close_asked`.
func close_requested() -> bool:
	return close_asked


## Counts the wish.
func exit_after_frame() -> void:
	exit_wishes += 1
