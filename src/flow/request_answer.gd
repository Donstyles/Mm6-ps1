## The answer to a request, given at once in the frame it is asked (rule 8).
class_name RequestAnswer
extends RefCounted

## Yes; no, with a reason; or held (rule 8a).
enum Answer { YES, NO, HELD }

## The answer.
var answer: RequestAnswer.Answer
## Rule 11a's refusal reason; `&""` for a yes.
var why: StringName
