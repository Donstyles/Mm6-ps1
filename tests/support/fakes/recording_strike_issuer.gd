## Test double for `StrikeIssuer` (ADR-0010 Decision 11): keeps every answer it is handed, in
## order. Records only, as the real adapters do, unless a test sets `on_answered` to make it
## misbehave (for example, to strike again from inside the answer).
class_name RecordingStrikeIssuer
extends StrikeIssuer

## Every answer handed to `answered`, in order.
var answers: Array[StrikeAnswer] = []
## Called with the answer after it is kept, when a test sets it.
var on_answered: Callable = Callable()


## Keeps the answer, then calls `on_answered` if set.
func answered(answer: StrikeAnswer) -> void:
	answers.append(answer)
	if on_answered.is_valid():
		on_answered.call(answer)
	return
