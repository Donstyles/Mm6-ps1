## Test double for `GameQuit` (ADR-0004 amendment 2026-12-13 (A)): counts the calls.
class_name RecordingGameQuit
extends GameQuit

## How many times `quit_game()` was called.
var calls: int = 0


## Counts the call.
func quit_game() -> void:
	calls += 1
