## Test double for `ModeChoices`: records each choice and answers with `next_answer`.
class_name RecordingModeChoices
extends ModeChoices

## Every call so far, each `[mode_id, choice]`.
var chosen: Array[Array] = []
## What every `choose` answers.
var next_answer: RequestAnswer = RequestAnswer.new()


## Records the call.
func choose(mode_id: StringName, choice: StringName) -> RequestAnswer:
	chosen.append([mode_id, choice])
	return next_answer
