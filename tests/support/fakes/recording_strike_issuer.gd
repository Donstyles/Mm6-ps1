## Test double for `StrikeIssuer` (ADR-0010 Decision 11): keeps every answer it is handed, in
## order. Records only, as the real adapters do.
class_name RecordingStrikeIssuer
extends StrikeIssuer

## Every answer handed to `answered`, in order.
var answers: Array[StrikeAnswer] = []


## Keeps the answer.
func answered(answer: StrikeAnswer) -> void:
	answers.append(answer)
	return
